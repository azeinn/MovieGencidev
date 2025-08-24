//
//  ContentView.swift
//  MovieGencidev
//
//  Created by ahmad zen on 24/08/25.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) var modelContext
    @StateObject private var viewModel: MovieListViewModel

    init() {
        _viewModel = StateObject(wrappedValue: MovieListViewModel(modelContext: nil))
    }

    var body: some View {
        NavigationView {
            content
                .navigationTitle("Popular Movies")
                .toolbar {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        if viewModel.isLoading {
                            ProgressView()
                        }
                    }
                }
                .onAppear {
                    if viewModel.modelContext == nil {
                        viewModel.setModelContext(modelContext)
                        viewModel.loadCachedMovies()

                        Task { await viewModel.fetchMoviesFromAPI(page: 1) }
                    }
                }
                .alert(viewModel.errorMessage ?? "", isPresented: $viewModel.showError) {
                    Button("OK", role: .cancel) {}
                }
                .searchable(text: $viewModel.searchText, prompt: "Search movies")
        }
    }

    @ViewBuilder
    private var content: some View {
        if viewModel.isLoading && viewModel.movies.isEmpty {
            loadingView
        } else if viewModel.filteredMovies.isEmpty {
            emptyView
        } else {
            movieList
        }
    }

    private var loadingView: some View {
        VStack {
            ProgressView("Loading movies...")
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var emptyView: some View {
        VStack {
            Text("No movies available.")
                .foregroundColor(.secondary)
            if !viewModel.isLoading {
                Button("Retry") {
                    Task { await viewModel.fetchMoviesFromAPI() }
                }
                .padding(.top, 8)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var movieList: some View {
        List {
            ForEach(viewModel.filteredMovies, id: \.id) { movie in
                NavigationLink(destination: MovieDetailView(movie: movie)) {
                    MovieRowView(movie: movie)
                }
            }

            
        }
        .listStyle(.plain)
        .refreshable {
            await viewModel.fetchMoviesFromAPI(page: 1)
        }
    }
}

